class EcolesController < ApplicationController
  def index
    @ecoles = Ecole.all
  end
  def show
    @ecole = Ecole.find(params[:id])
  end
  def new
    @ecole = Ecole.new
  end
  def create 
   @ecole = Ecole.new(ecole_params)
   if @ecole.save 
    redirect_to @ecole
   else
    render :new, status: :unprocessable_entity
   end
  end
  def edit
    @ecole = Ecole.find(params[:id]) 
  end
  def update
    @ecole = Ecole.find(params[:id])
    if @ecole.update(ecole_params)
      redirect_to @ecole
    else
      render :edit, status: :unprocessable_entity
    end
  end    
  private
  def ecole_params
    params.expect(ecole: [:nom, :ville, :etape])
  end
end
