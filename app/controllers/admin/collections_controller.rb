module Admin
  class CollectionsController < BaseController
    def index
      @collections = Collection.ordered.includes(:products)
    end

    def new
      @collection = Collection.new
    end

    def create
      @collection = Collection.new(collection_params)
      if @collection.save
        redirect_to admin_collections_path, notice: "Collection created"
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @collection = Collection.find(params[:id])
    end

    def update
      @collection = Collection.find(params[:id])
      if @collection.update(collection_params)
        redirect_to admin_collections_path, notice: "Collection updated"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      Collection.find(params[:id]).destroy
      redirect_to admin_collections_path, notice: "Collection deleted"
    end

    private

    def collection_params
      params.require(:collection).permit(:title, :description, :position)
    end
  end
end
